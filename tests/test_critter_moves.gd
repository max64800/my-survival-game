extends TestCase
## F1182: the beetle and the spider attack and flinch with their own legs, jaws and body (CritterMoves).


func _model(kind: String) -> Node3D:
	var d: Dictionary = Monsters.LIST[kind]
	var m := MonsterModel.build(d.shape, d.color, 1.0, false, kind, 1)
	tree.root.add_child(m)
	return m


func test_beetle_opens_and_snaps_its_jaws() -> void:
	var m := _model("rock_beetle")
	check(CritterMoves.has_moves(m), "the beetle moves its own parts")
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	CritterMoves.pose(m, 0.0, 0.0, 0.0)
	var jaw: MeshInstance3D = (m.get_meta("jaws") as Array)[0][0]
	var rest := jaw.rotation.y
	var leg: MeshInstance3D = (m.get_meta("legs") as Array)[0][0]
	var leg_rest := leg.rotation
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	CritterMoves.pose(m, 0.84, 0.0, 0.0)  # peak spread, before the closing stroke
	check(absf(jaw.rotation.y - rest) > 0.5, "the wind-up opens the mandibles wide (%.2f)" % (jaw.rotation.y - rest))
	check(leg.rotation.distance_to(leg_rest) > 0.1, "and moves the legs")
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	CritterMoves.pose(m, 0.0, 1.0, 0.0)
	check(signf(jaw.rotation.y - rest) == -signf((m.get_meta("jaws") as Array)[0][2]), "the blow snaps them shut past closed")
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	CritterMoves.pose(m, 0.0, 0.0, 0.0)
	check(is_equal_approx(jaw.rotation.y, rest) and leg.rotation.is_equal_approx(leg_rest), "then back to rest, nothing piles up")
	m.queue_free()


func test_spider_rears_with_front_legs_up() -> void:
	var m := _model("cave_spider")
	check(CritterMoves.has_moves(m), "the spider moves its own parts")
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	var flat := m.rotation.x
	CritterMoves.pose(m, 1.0, 0.0, 0.0)
	check(m.rotation.x > flat + 0.3, "it rears up, nose high (%.2f)" % (m.rotation.x - flat))
	m.queue_free()


func test_bat_raises_wings_then_dives() -> void:
	var m := _model("cave_bat")
	check(CritterMoves.flaps(m) and not CritterMoves.has_moves(m), "the bat flaps its own wings (no legs)")
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	CritterMoves.pose(m, 0.0, 0.0, 0.0)
	var w: Array = (m.get_meta("wings") as Array)[0]
	var rest: float = (w[0] as MeshInstance3D).rotation.z
	var pitch := m.rotation.x
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	CritterMoves.pose(m, 1.0, 0.0, 0.0)
	check(((w[0] as MeshInstance3D).rotation.z - rest) * float(w[2]) > 0.5, "the wind-up raises the wings high")
	MonsterModel.animate(m, 0.0, 1.0, 1.0)
	CritterMoves.pose(m, 0.0, 1.0, 0.0)
	check(((w[0] as MeshInstance3D).rotation.z - rest) * float(w[2]) < -0.8, "the bite slams them down")
	check(m.rotation.x < pitch - 0.3, "and it dives nose-first")
	m.queue_free()
