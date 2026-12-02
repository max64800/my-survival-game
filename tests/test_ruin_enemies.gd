extends TestCase
## F1125 (owner, Dec 2): every stone or brick ruin (Stonehold, Hearthbrick; not the wood shacks or camps) gets a few
## easy enemies: a couple of skeletons and 1-2 ghosts, spread out, never together, and no beetles or snails.


func test_a_couple_of_skeletons_and_one_or_two_ghosts() -> void:
	for roll in [0.1, 0.9]:
		var k: Array = MonsterManager.ruin_guard_kinds(roll)
		check(k.count("tunnel_rat") == 2, "two skeletons")
		check(k.count("ghost_a") in [1, 2], "one or two ghosts")
		check(k.size() == k.count("tunnel_rat") + k.count("ghost_a"), "no beetles, snails or anything else")
		for kind in k:
			check(Monsters.LIST.has(kind), "%s is a real creature" % kind)
	check(MonsterManager.ruin_guard_kinds(0.1).size() == 4 and MonsterManager.ruin_guard_kinds(0.9).size() == 3, "sometimes 2 ghosts")


func test_easy_and_spread_out() -> void:
	check(float(MonsterManager.RUIN_GUARD_TOUGH.hp) < 1.0, "easier than in a dungeon")
	check(MonsterManager.RUIN_GUARD_APART >= 6.0, "never together")


func test_only_stone_and_brick_ruins() -> void:
	var props := (load("res://src/world/cave_maker.gd") as Script).get_script_property_list().map(func(p): return p.name)
	for name in MonsterManager.RUIN_GUARD_SPOTS:
		check(props.has(name), "%s is a ruin the world knows" % name)
	for wood in ["outpost_spot", "tower_spot"]:
		check(not MonsterManager.RUIN_GUARD_SPOTS.has(wood), "%s keeps its own rule (beetles / empty first cave)" % wood)
