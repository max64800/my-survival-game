extends TestCase


class ReadyWorld extends World:
	func is_ready_at(_point: Vector3, _radius := 2.0) -> bool:
		return true


func test_world_rules_keep_generation_locked_and_round_trip() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	var auth := GameAuthority.new()
	auth.rules = WorldRules.read({terrain = 2, deposits = 0})
	auth.drops_root = Node3D.new()
	root.add_child(auth.drops_root)
	root.add_child(auth)
	var player := Node3D.new()
	root.add_child(player)
	var ps := auth.add_player(1, player)
	var before: int = ps.progress.xp
	check(auth.set_world_rules({terrain = 0, deposits = 2, xp = 5, gathering = 10, light_fuel = false}),
		"host can change the gameplay rules")
	check_eq(auth.rules.terrain, 2, "the terrain stays locked")
	check_eq(auth.rules.deposits, 0, "deposits stay locked")
	auth.give_xp(1, 10, "mining")
	check_eq(ps.progress.xp - before, 50, "the host applies the character XP multiplier")
	check_eq(ps.progress.skill_xp.mining, 50, "the same multiplier applies to skills gained by use")
	auth.spawn_gathered("stone", 2, Vector3.ZERO)
	check_eq(auth.drops_root.get_child(0).count, 20, "gathering multiplies the amount in the drop")
	var snap := auth.snapshot()
	check_eq(WorldRules.from_snapshot(snap), auth.rules, "the world snapshot carries the settings")
	check_eq(WorldRules.from_snapshot({}), WorldRules.DEFAULTS, "an older save gets the default rules")
	check_eq(WorldRules.read({xp = 99}).xp, 1, "invalid settings fall back to defaults")
	root.free()


func test_torch_fuel_expires_and_can_be_disabled_live() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	var auth := GameAuthority.new()
	root.add_child(auth)
	var player := Node3D.new()
	root.add_child(player)
	var ps := auth.add_player(1, player)
	var light := OmniLight3D.new()
	root.add_child(light)
	auth.register_torch("p12", light)
	auth._tick_torches(GameAuthority.TORCH_FUEL + 1.0)
	check(not light.visible, "a spent torch goes out")
	check_eq(auth.snapshot().torch_fuel["p12"], 0.0, "the saved torch is spent")
	auth.set_world_rules({light_fuel = false})
	check(light.visible, "unlimited fuel lights an empty torch")
	auth.set_world_rules({light_fuel = true})
	check(not light.visible, "switching back resumes the saved fuel")
	ps.inventory.add("rootwood", 1)
	check(not auth.request_refill(1, "p12"), "wood cannot refill the torch")
	ps.inventory.add("crystal_blue", 2)
	check(auth.request_refill(1, "p12") and light.visible, "a crystal refills and relights the torch")
	check_eq(ps.inventory.count_of("crystal_blue"), 1, "the torch uses one crystal")
	ps.fuel = 0.0
	check(auth.request_refill(1), "a crystal refills the lantern")
	check_eq(ps.inventory.count_of("crystal_blue"), 0, "the lantern uses one crystal")
	check(not auth.request_refill(1), "the lantern also requires crystal fuel")
	root.free()


func test_world_rules_panel_edits_only_allowed_settings() -> void:
	var panel := WorldRulesPanel.new()
	tree.root.add_child(panel)
	panel.setup(WorldRules.read({gathering = 10, terrain = 2}), false, true)
	check_eq(panel.values().gathering, 10, "the panel displays the selected gathering rate")
	check(not panel.find_child("gathering", true, false).disabled, "the host can change gathering")
	check(panel.find_child("terrain", true, false).disabled, "terrain is locked once the world starts")
	panel.free()


func test_full_ruin_cost_uses_normal_piece_prices() -> void:
	var auth := GameAuthority.new()
	tree.root.add_child(auth)
	var ruin := {origin = Vector3.ZERO, turn = 0}
	var reduced := auth.builder.ruin_needs("wooden_watchtower", ruin)
	auth.set_world_rules({full_rebuild_cost = true})
	var full := auth.builder.ruin_needs("wooden_watchtower", ruin)
	var expected := {}
	var blueprint := BlueprintLibrary.make("wooden_watchtower")
	for piece in blueprint.world_pieces(ruin.origin, ruin.turn):
		for id in Pieces.cost(piece.piece, piece.family):
			expected[id] = expected.get(id, 0) + Pieces.cost(piece.piece, piece.family)[id]
	check_eq(full, expected, "each repair costs what it normally costs to build that piece")
	check(int(full.get("plank_root", 0)) > int(reduced.get("plank_root", 0)), "full cost exceeds the reduced price")
	auth.free()


func test_dungeon_group_respawns_after_the_last_enemy_dies() -> void:
	var auth := GameAuthority.new()
	tree.root.add_child(auth)
	auth.world = ReadyWorld.new()
	auth.add_child(auth.world)
	var manager := auth.monsters
	var room := {center = Vector3.ZERO}
	var spawned := []
	var spawn := func(_room: Dictionary) -> Array:
		spawned.append(true)
		manager._pending[10] = func(): pass
		return [10]
	var wait := MonsterManager.DUNGEON_RESPAWN
	manager._group_step(1, room, 0.0, wait, spawn)
	manager._pending.erase(10)
	manager._clock = wait + 1.0
	manager._group_step(1, room, 0.0, wait, spawn)
	check_eq(spawned.size(), 1, "the timer starts when the room is cleared, even if the fight lasted past it")
	manager._clock += wait
	manager._group_step(1, room, 0.0, wait, spawn)
	check_eq(spawned.size(), 2, "the whole group returns at the end of the timer")
	auth.free()
