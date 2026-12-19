extends TestCase
## First-cavern art stays local, and decoration never changes a plant's ID.


func test_opening_fades_at_the_rock_boundary() -> void:
	var at := Vector3(44, -20, 70)
	var room := {center = at, radii = Vector3(24, 12, 36)}
	check(World.opening_weight({}, at) == 0.0, "legacy rooms keep their light")
	check(World.opening_weight(room, at) == 1.0, "centre gets the new light")
	var lip := World.opening_weight(room, at + Vector3.RIGHT * 24)
	check(lip > 0.0 and lip < 1.0, "light blends into the tunnel")
	check(World.opening_weight(room, at + Vector3.UP * 14) == 0.0, "no bleed above")
	check(World.opening_weight(room, at - Vector3.FORWARD * 42) == 0.0, "no bleed into the next room")


func test_ferns_keep_their_anchors_and_ids() -> void:
	var life := CaveLife.new()
	life._opening = {center = Vector3.ZERO, radii = Vector3.ONE * 12}
	var picks := []
	for p in [Vector3.ZERO, Vector3.RIGHT * 20]:
		picks.append({xform = Transform3D(Basis.IDENTITY, p), id = picks.size(), color = Color.WHITE, custom = Color(1, 0, 0, 0)})
	var batch := life._make_set("fern", picks)
	check(batch.xforms[0].basis.x.length() > 1.5, "opening fronds are larger")
	check(batch.xforms[1] == picks[1].xform, "outside fern unchanged")
	check(batch.ids == PackedInt32Array([0, 1]), "same harvest IDs")
	check(batch.xforms[0].origin == picks[0].xform.origin and picks[0].custom.b == 0, "anchor and saved plan stay untouched")
	life.free()


func test_opening_fronds_load_and_clear_with_the_ground() -> void:
	var grass := MushroomGrass.new()
	for i in MushroomGrass.MODELS.size():
		grass._meshes.append(null)
		grass._mats.append(null)
	grass._add_fronds()
	var n := MushroomGrass.MODELS.size()
	check(grass._meshes.size() == n + 3 and grass._mats.size() == n + 3, "grove fern has a mesh and material")
	var p := Vector3(1.6, 0, 0.7)
	grass._finish([{pos = p, up = Vector3.UP, scale = 1.5, spin = 0.0, model = 0}])
	check(grass.count() == 1 and grass._patches[Vector2i.ZERO].xforms[n].size() == 1, "one tuft became one frond")
	grass.clear_ground(p, 1)
	check(grass.count() == 0, "building or digging clears the frond")
	grass.free()


func test_fungus_attaches_to_bark_and_skips_holes() -> void:
	var trunk := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var skin := ConcavePolygonShape3D.new()
	skin.set_faces(PackedVector3Array([Vector3(-1,-1,1), Vector3(1,-1,1), Vector3(0,1,1)]))
	collision.shape = skin
	trunk.add_child(collision)
	var anchor := RootPillars._shelf_anchor(trunk, Vector3.ZERO, Vector3.BACK, 2.0)
	check(anchor.is_equal_approx(Vector3(0,0,0.95)), "shelf tucks into the bark")
	check(not RootPillars._shelf_anchor(trunk, Vector3.UP*2, Vector3.BACK, 2.0).is_finite(), "skip the gap")
	trunk.free()


func test_stone_inlay_is_local_and_keeps_camera_fading() -> void:
	var mesh := BoxMesh.new()
	mesh.material = StandardMaterial3D.new()
	var wall := MeshInstance3D.new()
	wall.mesh = mesh
	PieceNode._apply_masonry(wall)
	var mat := wall.get_active_material(0) as ShaderMaterial
	check(mat != null and mat.get_shader_parameter("hewn") == 1.0, "stone finish on wall")
	check(mesh.material is StandardMaterial3D, "shared source is unchanged")
	var fade := CameraFade._own_copy(mat)
	check(fade and fade.get_shader_parameter("hewn") == 1.0, "camera fade keeps ornament")
	PieceNode._apply_masonry(wall, true)
	var ring := wall.get_active_material(0) as ShaderMaterial
	check(ring.get_shader_parameter("hewn") == 2.0, "round door has a copper ring")
	check(mat.get_shader_parameter("hewn") == 1.0, "door does not change walls using the same source")
	wall.free()


func test_creature_paint_preserves_eyes_and_restores_surfaces() -> void:
	for kind in ["rock_beetle", "rock_snail", "cave_bat"]:
		var m := Monster.new()
		var data: Dictionary = Monsters.LIST[kind]
		m.model = MonsterModel.build(data.shape, data.color, data.size, false, kind)
		m.add_child(m.model)
		var eyes = m.model.get_meta("eye_mat")
		var painted := {}
		var expected := {"rock_beetle": "beetle_shell", "rock_snail": "snail", "cave_bat": "bat"}
		for part: MeshInstance3D in m.model.find_children("*", "MeshInstance3D", true, false):
			for i in part.mesh.get_surface_count():
				var mat := part.get_active_material(i) as ShaderMaterial
				if mat and mat.shader.resource_path == "res://src/art/%s.gdshader" % expected[kind]:
					check(mat.get_shader_parameter("paint") is Texture2D, kind+" has its painted texture")
					painted[[part, i]] = mat
		check(not painted.is_empty(), kind+" has its own creature shader")
		m._cavern_detail(true)
		for key in painted:
			check(key[0].get_active_material(key[1]) == painted[key], kind+" keeps its own paint inside")
		check(m.model.get_meta("eye_mat") == eyes, kind+" keeps its eyes")
		for skin in m._cavern_skins:
			check(skin.part.get_active_material(skin.index) == skin.paint, kind+" detail applied")
		m._cavern_detail(false)
		for key in painted:
			check(key[0].get_active_material(key[1]) == painted[key], kind+" keeps its own paint outside")
		for skin in m._cavern_skins:
			check(skin.part.get_surface_override_material(skin.index) == skin.old, kind+" original surface restored")
		m.free()


func test_cutting_a_pillar_removes_shelves_and_light() -> void:
	var grove := RootPillars.new()
	tree.root.add_child(grove)
	grove._opening = {center = Vector3(2, 5, 2), radii = Vector3.ONE * 20}
	grove._add_tree(1, {top = Vector3.UP * 10, bottom = Vector3.ZERO, spin = 0.0, width = 9.0, model = 0}, "tree")
	var body: StaticBody3D = grove._trees[1].body
	var fixtures := body.get_children()
	check(body.find_children("*", "OmniLight3D", true, false).size() == 1, "one light per pillar")
	grove._show(1, "broken")
	for fixture in fixtures:
		check(fixture.is_queued_for_deletion(), "all parts of the old tree leave together")
	grove.free()


func test_all_three_bark_mesh_variants_follow_the_source_trunk() -> void:
	var grove := RootPillars.new()
	tree.root.add_child(grove)
	grove._opening = {center = Vector3(2, 5, 2), radii = Vector3.ONE * 20}
	for index in RootPillars.MODELS.size():
		grove._add_tree(index, {top = Vector3.UP * 10, bottom = Vector3.ZERO, spin = 1.4, width = 9.0, model = index}, "tree")
		var body: Node3D = grove._trees[index].body
		var trunk := body.get_child(0) as Node3D
		var count := 0
		for child in body.get_children():
			if child.scene_file_path.ends_with("hearth_root_%d.glb" % index):
				count += 1
				check(child.transform.is_equal_approx(trunk.transform), "carving follows the trunk's height and spin")
				check(child.find_children("*", "CollisionShape3D", true, false).is_empty(), "no extra collision")
				for part: MeshInstance3D in child.find_children("*", "MeshInstance3D", true, false):
					check(part.material_override is ShaderMaterial, "uses painted bark")
			check(not child.scene_file_path.contains("dtree_"), "no leaf cards on the giant root")
		check(count == 1, "one fitted bark mesh per tree")
	grove.free()
