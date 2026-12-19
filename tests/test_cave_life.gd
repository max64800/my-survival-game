extends TestCase
## Cave life (F188, src/art/cave_life.gd): moss, grass, small roots, lichen and ferns. Hand-built models that load
## with their painted pictures, the same patches on every computer, growing near life on real rock, gone where dug.


func test_models_load_with_their_pictures() -> void:
	for kind in CaveLife.KINDS:
		var mesh := CaveLife.mesh_of(kind)
		check(mesh != null and mesh.get_surface_count() > 0, "%s loads" % kind)
		if mesh == null:
			continue
		for i in mesh.get_surface_count():
			var m := mesh.surface_get_material(i)
			var tex: Texture2D = null
			if m is ShaderMaterial:
				var shader := m as ShaderMaterial
				tex = shader.get_shader_parameter("paint_tex" if shader.get_shader_parameter("medium_id") != null else "albedo_tex")
			elif m is StandardMaterial3D:
				tex = (m as StandardMaterial3D).albedo_texture
			check(tex != null, "%s part %d has its painted picture" % [kind, i])


func test_moss_is_drawn_in_fuzz_layers() -> void:
	var a := CaveLife.mesh_of("moss").surface_get_arrays(0)
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	check(c.size() > 0 and c[0].a == 0.0 and is_equal_approx(c[c.size() - 1].a, 1.0), "moss layers go from the cushion (0) to the tips (1)")
	check(CaveLife.mesh_of("moss").surface_get_material(0) is ShaderMaterial, "moss uses the fuzzy shader")
	check(CaveLife.mesh_of("grass").get_surface_count() == 2, "grass: soil and blades")


func test_same_cave_same_patches() -> void:
	var maker := CaveMaker.new(12)
	var t := Time.get_ticks_msec()
	var a := CaveLife.plan(maker, GlowPlacer.place(maker))
	print("        (%d plants in %d ms)" % [a.size(), Time.get_ticks_msec() - t])
	var other := CaveMaker.new(12)
	var b := CaveLife.plan(other, GlowPlacer.place(other))
	check_eq(a.size(), b.size(), "same number of plants")
	if a.size() == b.size() and a.size() > 0:
		var i := a.size() / 2
		check(a[i].xform.is_equal_approx(b[i].xform), "same place")
		check_eq(a[i].kind, b[i].kind, "same kind")


func test_patches_near_life_on_real_rock() -> void:
	var maker := CaveMaker.new(12)
	var spots := GlowPlacer.place(maker)
	var plants := CaveLife.plan(maker, spots)
	var counts := {}
	var lonely := 0
	var floating := 0
	var rock := CaveLife.Rock.new(maker)  # the rock as it is drawn
	for j in plants.size():
		var p: Dictionary = plants[j]
		counts[p.kind] = counts.get(p.kind, 0) + 1
		var at: Vector3 = p.xform.origin
		var up: Vector3 = p.xform.basis.y.normalized()
		if rock.at(at - up * 0.3) >= 0.0:
			floating += 1  # no rock just under it
		if j % 4 != 0 or p.kind in ["gravel", "gravel_b", "tinycaps"]:  # (those go almost everywhere)
			continue
		var near := false
		for s in spots:
			var flat := Vector2(s.pos.x - at.x, s.pos.z - at.z).length()
			if (s.kind == GlowPlacer.DRIP and flat <= 4.2 and s.pos.y > at.y) or s.pos.distance_to(at) <= 4.2:
				near = true
				break
		if not near:
			lonely += 1
	print("        %s" % counts)
	check(plants.size() >= 2000, "a cave that doesn't look empty (got %d plants)" % plants.size())
	for kind in ["fern", "rootlet", "lichen", "gravel", "gravel_b", "tinycaps"]:
		check(counts.get(kind, 0) >= 10, "enough %s (got %d)" % [kind, counts.get(kind, 0)])
	for kind in CaveLife.GONE:  # (owner F404, Nov 19: no moss blobs or spiky grass on the floors any more)
		check_eq(counts.get(kind, 0), 0, "no %s" % kind)
	check_eq(lonely, 0, "everything grows in a patch near a glowing thing, a drip or a root")
	check(floating <= plants.size() / 50, "(almost) everything has rock right under it (%d floating)" % floating)


func test_digging_removes_what_grew_there() -> void:
	var maker := CaveMaker.new(12)
	var life := CaveLife.new()
	life.build(maker, GlowPlacer.place(maker))
	var x := life.nearest("fern", Vector3.ZERO)  # (was moss: gone from the floors, F404)
	check(x.origin != Vector3.INF, "there is a fern")
	life._on_rock_changed(x.origin, 0.5)
	var y := life.nearest("fern", x.origin)
	check(y.origin.distance_to(x.origin) > 0.01, "the fern where the rock was dug is gone (%s, %s)" % [x.origin, y.origin])
	life.free()


## Owner F197: a swing that lands on a fern or a small root breaks it; every computer removes it. (Grass is gone: F404.)
func test_hitting_a_fern_breaks_it() -> void:
	var maker := CaveMaker.new(12)
	var life := CaveLife.new()
	life.build(maker, GlowPlacer.place(maker))
	var g := life.nearest("fern", Vector3.ZERO)
	check(g.origin != Vector3.INF, "there is a fern")
	var id := life.breakable_at(g.origin + Vector3(0.1, 0.0, 0.05))
	check(id >= 0, "a swing next to the tuft finds it")
	life.remove_plant(id)
	check(life.position_of(id) == Vector3.INF, "it's gone")
	check(life.breakable_at(life.nearest("lichen", Vector3.ZERO).origin, 0.05) == -1, "lichen doesn't break (only ferns, small roots)")
	life.free()


## Owner, Nov 17 ("I'm missing a ton of wood"): small roots are breakable roots (they drop wood) and grow back.
func test_small_roots_break_and_grow_back() -> void:
	var maker := CaveMaker.new(12)
	var life := CaveLife.new()
	life.build(maker, GlowPlacer.place(maker))
	var r := life.nearest("rootlet", Vector3.ZERO)
	check(r.origin != Vector3.INF, "there are small roots")
	var id := life.breakable_at(r.origin + Vector3(0.05, 0.1, 0.0))
	check(id >= 0 and life.kind_of(id).begins_with("rootlet"), "a swing finds the small root (kind %s)" % life.kind_of(id))
	var home := life.home_of(id)
	life.remove_plant(id)
	check(life.position_of(id) == Vector3.INF, "it's gone")
	check(life.home_of(id) == home, "the game still knows where it grew")
	life.restore_plant(id)
	check(life.position_of(id) == home, "it grows back in the same place")
	life.free()


## F630 (owner, Nov 22: the "bees", the little moths round the crystals, "fly too fast and not gracefully; very sharp
## turns"): they drift slowly and swing round gently, never darting or snapping to a new way.
func test_moths_fly_slow_and_turn_gently() -> void:
	var cc := CaveCritters.new()
	tree.root.add_child(cc)
	var body := Node3D.new()
	cc.add_child(body)
	var m := {node = body, wings = [Node3D.new(), Node3D.new()], anchor = Vector3.ZERO, phase = 0.0, goal = Vector3.ZERO,
		vel = Vector3.ZERO, wait = 0.0, speed = CaveCritters.MOTH_FAST, wob = 3.5}
	var fastest := 0.0
	var sharpest := 0.0
	for i in 600:
		var before := body.global_basis.z
		cc._moth(m, Vector3.ZERO, 0.05)
		fastest = maxf(fastest, (m.vel as Vector3).length())
		sharpest = maxf(sharpest, before.angle_to(body.global_basis.z))
	check(fastest < 1.0, "a moth drifts slowly (fastest %.2f m/s; it darted at up to 4)" % fastest)
	check(rad_to_deg(sharpest) < 12.0, "and swings round gently (sharpest %.0f° in a 20th of a second)" % rad_to_deg(sharpest))
	for w in m.wings:
		w.free()
	cc.free()


func test_plants_follow_a_walker_and_clear_on_leave() -> void:
	var plants := CaveLife.new()
	tree.root.add_child(plants)
	plants.walkers = Node3D.new()
	plants.add_child(plants.walkers)
	var fern := ShaderMaterial.new()
	fern.shader = preload("res://src/art/plant_bend.gdshader")
	plants._bend_mats.append(fern)
	var dwarf := Node3D.new()
	plants.walkers.add_child(dwarf)
	dwarf.position = Vector3(2, 3, 4)
	plants._process(0.016)
	plants._process(0.016)
	check_eq(fern.get_shader_parameter("pushers")[0], Vector4(2, 3, 4, 1), "standing position")
	dwarf.position.x += 1.0
	plants._process(0.016)
	check_eq(fern.get_shader_parameter("pushers")[0], Vector4(3, 3, 4, 1), "moving position")
	dwarf.free()
	plants._process(0.016)
	check_eq(fern.get_shader_parameter("pushers")[0], Vector4.ZERO, "removed dwarf releases the fern")
	plants.queue_free()
