extends TestCase
## F1139 (owner, Dec 4: "the game still freezes for 5-15 s when you get close to a dungeon"): as you come near, a
## dungeon wakes its 20-30 creatures, and fitting each bat's, snail's, beetle's or spider's hit bubbles read its model
## back from the graphics card (~0.1 s each). Each model part is read once now (or behind the loading screen).


func _beast(kind: String, seed: int) -> Node3D:
	var data: Dictionary = Monsters.LIST[kind]
	var m := MonsterModel.build(data.shape, data.color, float(data.size), false, kind, seed)
	tree.root.add_child(m)
	HitShapes.for_monster(m, kind, data)
	return m


func test_a_second_creature_of_a_look_reads_nothing_again() -> void:
	for kind in ["cave_bat", "rock_snail", "rock_beetle", "cave_spider"]:
		var a := _beast(kind, 3)
		await frames(2)
		var r := HitShapes.reads
		check(r > 0, "%s: the first one did read its model (so the check below means something)" % kind)
		var b := _beast(kind, 3)
		await frames(2)
		check_eq(HitShapes.reads, r, "%s: the second one fits its bubbles without reading its model again" % kind)
		var ha := a.get_node_or_null("HitShapes") as HitShapes
		var hb := b.get_node_or_null("HitShapes") as HitShapes
		check(ha != null and hb != null and ha.parts.size() > 0, "%s: it has hit bubbles" % kind)
		if ha and hb:
			check_eq(hb.parts.size(), ha.parts.size(), "%s: the same bubbles as the first" % kind)
		a.free()
		b.free()


func test_the_loading_screen_reads_every_creature_look_first() -> void:
	Look.start_preloading(["creatures"])
	Look.finish_preloading()
	HitShapes.warm_corners(Look._forged.values())
	var r := HitShapes.reads
	var m := _beast("cave_bat", 7)
	await frames(2)
	check_eq(HitShapes.reads, r, "after the loading screen, a new bat reads nothing from the graphics card")
	m.free()


func test_corners_are_the_real_corners() -> void:
	var box := BoxMesh.new()
	box.size = Vector3(2, 4, 6)
	var pts := HitShapes.mesh_corners(box)
	var bb := AABB(pts[0], Vector3.ZERO) if pts.size() > 0 else AABB()
	for p in pts:
		bb = bb.expand(p)
	check_near(bb.size.x, 2.0, 0.001, "box width")
	check_near(bb.size.z, 6.0, 0.001, "box depth")
	check(pts.size() == 8, "each corner kept once (got %d)" % pts.size())
